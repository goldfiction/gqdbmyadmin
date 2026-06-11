gqmysql=require "gqmysql2"

log=console.log

that=this

#TOvvDO: common_o
#TOvvDO: connect logic
#TOvvDO: read
#TODvvO: upsert
#TOvvDO: delete
#TOvvDO: appHandler

o_default =
  connection:
    host: "mysql",
    port:3306,
    user: "admin",
    password: "password",
    database: "db",
    route: "/api/db",
    table: "test"
  key:{}
  data:{}
  limit: 10

parseJSONNum = (jsonString)->
    parsedData = JSON.parse jsonString,(key, value)=>
        if typeof value == "number"
            return Math.trunc(value)
        if typeof value == 'string' && !isNaN(value) && value.trim() != ""
            return parseInt(value, 10)
        return value
    return parsedData

parseJSONNum2 = (jsonString)->
    for own key,value of jsonString
        if typeof value == "number"
            jsonString[key]=Math.trunc(value)
        if typeof value == 'string' && !isNaN(value) && value.trim() != ""
            jsonString[key]=parseInt(value, 10)
    return jsonString

# @find
# o.connection
# o.key
# o.limit

# docs

@find=(o,cb)->
  gqmysql.find o,(e,o)->
    cb(e,o.result)

@upsert=(o,cb)->
  gqmysql.upsert o,(e,r)->
    console.log("r object 1")
    console.log r
    cb e,"OK"

@delete=(o,cb)->
  gqmysql.delete o,(e,o)->
    cb e,o.result

mysqllib=this
keepO=null
@appHandler=(app)->  
  app.post "/mysql/read",(req,res)->
    o=req.body||keepO
    o.key=o.key||{}
    log o
    mysqllib.find o,(e,docs)->
      if e
        log e
        res.send 404,e.Message
      else
        log docs
        res.send 200,JSON.stringify(docs)
  
  app.post "/mysql/delete",(req,res)->
    o=req.body||keepO
    o.key=parseJSONNum2 o.key
    o.data=parseJSONNum2 o.data
    log o
    mysqllib.delete o,(e,o)->
      if e
        log e
        res.send 404,e.Message
      else
        res.send 200,"OK"
  
  app.post "/mysql/upsert",(req,res)->
    o=req.body||keepO
    o.key=parseJSONNum2 o.key
    o.data=parseJSONNum2 o.data
    log o
    mysqllib.upsert o,(e,o)->
      console.log("o object")
      console.log(o)
      if e
        res.send 404,e.Message
      else
        res.send 200,"OK"
  return app