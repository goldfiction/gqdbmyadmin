dataArray = null;
selectdata = function (index) {
    //salert(index)
    $("#findblock").val("{\"id\":\""+dataArray[index]['id']+"\"}")
    $("#datablock").val(JSON.stringify(dataArray[index],null,2))
}

fixJSON = function (data) {
    let validJSON = data.replace(/(\s*?{\s*?|\s*?,\s*?)(['"])?([a-zA-Z0-9]+)(['"])?:/g, '$1"$3":');
    return validJSON;
}

parseJSONNum = function (jsonString) {
    parsedData = JSON.parse(jsonString, (key, value) => {
        // 1. Handle actual numbers
        if (typeof value === 'number') {
            return Math.trunc(value);
        }
  
        // 2. Handle numeric strings (converts "95.5" to 95)
        if (typeof value === 'string' && !isNaN(value) && value.trim() !== '') {
            return parseInt(value, 10);
        }
  
        return value;
    });
    return parsedData;
}

getConnection = function () {
    return {
        host: $("#hostinput").val()||"localhost",
        port: $("#portinput").val()||"27017",
        user: $("#usernameinput").val()||"root",
        password: $("#passwordinput").val()||"password",
        database: $("#dbinput").val()||"db",
        table: $("#tableinput").val()||"test",
        route: "/api/db",
    }
}

dataTable = function (data) {
    dataArray = data;
    $("#datatable").html("<tbody></tbody>")
    $tableBody = $('#datatable tbody');
    $tableBody.empty();
    $.each(data, function (index, item) {
        const row = "<tr><td onclick=\"selectdata(" + index + ")\"><pre>" + JSON.stringify(item, null, 2) + "</pre></td></tr>";
        $tableBody.append(row);
    });
}

$(document).ready(function () {
    $("#findButton").on("click", function () {
        console.log(JSON.parse($("#findblock").val()))
        data = {
            connection: getConnection(),
            key: parseJSONNum($("#findblock").val()) || {},
            limit: 10
        }
        $.post("/mysql/read", data,function (data, status) {
            console.log(data)
            //$("#data").text(JSON.stringify(JSON.parse(data), null, 2))
            try {
                data = JSON.parse(data)
                dataTable(data)
            } catch (e) { }
        })
    })

    $("#deleteButton").on("click", function () {
        data={
            key: parseJSONNum($("#findblock").val()) || {},
            data: parseJSONNum($("#datablock").val()) || {},
            limit:JSON.parse($("#optionblock").val()).limit||200,
            connection: getConnection()
        }
        console.log(data)
        $.ajax({
            url: '/mysql/delete',
            type: 'POST', // Specify the method here
            data:data,
            success: function(result) {
                alert("entry deleted")
            },
            error: function(xhr, status, error) {
                alert("Error deleting:"+ error.message);
            }
        });
    })

    $("#upsertButton").on("click", function () {
        data = {
            key: parseJSONNum($("#findblock").val()),
            data: parseJSONNum($("#datablock").val()),
            limit:JSON.parse($("#optionblock").val()).limit||200,
            connection: getConnection()
        };
        //console.log(JSON.stringify(data))
        $.post('/mysql/upsert', data).done(function (result, status) {
            console.log(result)
            alert("entry upserted")
        }).fail(function(xhr, status, error) {
            alert("Error upserting:"+ error.message);
        });
    })

    $("#sqlButton").on("click", function () {
        data = {
            key: {},
            data: {},
            SQL: $("#findblock").val(),
            allowDirectQuery:true,
            limit:JSON.parse($("#optionblock").val()).limit||200,
            connection: getConnection()
        };
        //console.log(JSON.stringify(data))
        $.post('/mysql/read', data).done(function (result, status) {
            console.log(result)
            alert("SQL executed")
            try {
                data = JSON.parse(result)
                dataTable(data)
            } catch (e) { }

        }).fail(function(xhr, status, error) {
            alert("Error upserting:"+ error.message);
        });
    })
});