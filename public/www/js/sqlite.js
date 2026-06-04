dataArray = null;
selectdata = function (index) {
    //salert(index)
    $("#findblock").val("{\"_id\":\""+dataArray[index]['_id']+"\"}")
    $("#datablock").val(JSON.stringify(dataArray[index],null,2))
}

fixJSON = function (data) {
    let validJSON = data.replace(/(\s*?{\s*?|\s*?,\s*?)(['"])?([a-zA-Z0-9]+)(['"])?:/g, '$1"$3":');
    return validJSON;
}

$(document).ready(function () {
    $("#connectButton").on("click",function(){
        $.post("/sqlite/connect",{path:$("#connectinput").val()},function(data,status){
            //alert(data)
            $.post("/sqlite/tables", {}, function (data, status) {
                console.log(data)
            })
        })
    })
    $("#executeButton").on("click", function () {
        $.post("/sqlite/exec", { query: $("#findblock").val() }, function (data, status) {
            //console.log(status)
            //console.log(data)
            if (status == "success") {
                alert("OK")
            }
        }).fail(function (resp) { alert(resp.responseText) })
    })
    $("#findButton").on("click", function () {

        console.log(JSON.parse($("#findblock").val()))
        $.post("/sqlite/find",{table:$("#dbinput").val(),find:$("#findblock").val(),data:$("#datablock").val()},function (data, status) {
            console.log(data)
            //$("#data").text(JSON.stringify(JSON.parse(data), null, 2))
            data = JSON.parse(data)
            dataArray = data;
            $("#datatable").html("<tbody></tbody>")
            $tableBody = $('#datatable tbody');
            $tableBody.empty();
            $.each(data, function(index, item) {
            const row = "<tr><td onclick=\"selectdata("+index+")\"><pre>"+JSON.stringify(item,null,2)+"</pre></td></tr>";
            $tableBody.append(row);
            });
        })
    })
    $("#createButton").on("click", function () {
        $.post("/sqlite/insert", { data: { data:JSON.parse($("#datablock").val()),sql:$("#findblock").val() } }, function (data, status) {
            alert("entry created")
        }).fail(function (resp) { alert(resp.responseText) })
    })
    // TODO: make delete work
    $("#deleteButton").on("click", function () {
        $.ajax({
            url: '/sqlite/delete',
            type: 'POST', // Specify the method here
            data: {query:JSON.parse($("#datablock").val())},
            success: function(result) {
                alert("entry deleted")
            },
            error: function(xhr, status, error) {
                alert("Error deleting:"+ error.message);
            }
        });
    })
    $("#updateButton").on("click", function () {
        data = {query: { find: $("#findblock").val(), data: $("#datablock").val() }};
        console.log(JSON.stringify(data))
        $.ajax({
            url: '/nedbopt',
            type: 'PUT', // Specify the method here
            data: data,
            success: function(result) {
                alert("entry updated")
            },
            error: function(xhr, status, error) {
                alert("Error updating:"+ error.message);
            }
        });
    })
    $("#upsertButton").on("click", function () {
        data = {query: { find: $("#findblock").val(), data: $("#datablock").val() }};
        console.log(JSON.stringify(data))
        $.ajax({
            url: '/nedbopt',
            type: 'PATCH', // Specify the method here
            data: data,
            success: function(result) {
                alert("entry upserted")
            },
            error: function(xhr, status, error) {
                alert("Error upserting:"+ error.message);
            }
        });
    })

    $("#indexButton").on("click", function () {
        data = {query: { field: $("#findblock").val()}};
        console.log(JSON.stringify(data))
        $.ajax({
            url: '/nedb/index',
            type: 'POST', // Specify the method here
            data: data,
            success: function(result) {
                alert("index created")
            },
            error: function(xhr, status, error) {
                alert("Error:"+ error);
            }
        });
    })

    $("#uniqueIndexButton").on("click", function () {
        data = {query: { field: $("#findblock").val()}};
        console.log(JSON.stringify(data))
        $.ajax({
            url: '/nedb/uniqueindex',
            type: 'POST', // Specify the method here
            data: data,
            success: function(result) {
                alert("index created")
            },
            error: function(xhr, status, error) {
                //console.log(xhr)
                //console.log(status)
                //console.log(error)
                alert("Error:"+ xhr.responseText);
            }
        });
    })

});