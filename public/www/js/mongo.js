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
        $.post("/mongo/connect",{url:$("#connectinput").val(),db:$("#dbinput").val(),collection:$("#collectioninput").val()},function(data,status){
            console.log(data)
        })
    })
    $("#findButton").on("click", function () {
        console.log(JSON.parse($("#findblock").val()))
        $.post("/mongo/read",{key:JSON.parse($("#findblock").val()),url:$("#connectinput").val(),db:$("#dbinput").val(),collection:$("#collectioninput").val()},function (data, status) {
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
        $.post("/mongo/create", {
            key: JSON.parse($("#datablock").val()),
            data: JSON.parse($("#datablock").val()),
            sql: $("#findblock").val(),
            url: $("#connectinput").val(),
            db: $("#dbinput").val(),
            collection: $("#collectioninput").val()
        }, function(data, status) {
            alert("entry created")
        }).fail(function (resp) { alert(resp.responseText) })
    })
    $("#deleteButton").on("click", function () {
        $.ajax({
            url: '/mongo/delete',
            type: 'POST', // Specify the method here
            data: {
                key: JSON.parse($("#findblock").val()),
                url: $("#connectinput").val(),
                db: $("#dbinput").val(),
                collection: $("#collectioninput").val()
            },
            success: function(result) {
                alert("entry deleted")
            },
            error: function(xhr, status, error) {
                alert("Error deleting:"+ error.message);
            }
        });
    })
    $("#updateButton").on("click", function () {
        data = {
            key: JSON.parse($("#findblock").val()),
            data: JSON.parse($("#datablock").val()),
            url: $("#connectinput").val(),
            db: $("#dbinput").val(),
            collection: $("#collectioninput").val()
        };
        console.log(JSON.stringify(data))
        $.ajax({
            url: '/mongo/update',
            type: 'POST', // Specify the method here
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
        data = {
            key: JSON.parse($("#findblock").val()),
            data: JSON.parse($("#datablock").val()),
            url: $("#connectinput").val(),
            db: $("#dbinput").val(),
            collection: $("#collectioninput").val()
        };
        console.log(JSON.stringify(data))
        $.ajax({
            url: '/mongo/upsert',
            type: 'POST', // Specify the method here
            data: data,
            success: function(result) {
                alert("entry upserted")
            },
            error: function(xhr, status, error) {
                alert("Error upserting:"+ error.message);
            }
        });
    })
        $("#sqlButton").on("click", function () {
        data = {
            key: {},
            data: {},
            SQL: $("#findblock").val(),
            url: $("#connectinput").val(),
            db: $("#dbinput").val()
        };
        console.log(JSON.stringify(data))
        $.ajax({
            url: '/mongo/sql',
            type: 'POST', // Specify the method here
            data: data,
            success: function (result) {
                console.log(result)
                alert("SQL executed: \n"+result)
            },
            error: function(xhr, status, error) {
                alert("Error SQL:"+ error.message);
            }
        });
    })
});