mongodb = require("mongodb").MongoClient
ObjectID = require('mongodb').ObjectID

log=console.log

that=this

@newID=()->
  new ObjectID()

@isConnected=(dbClient,cb)->
  if !dbClient
    cb null,false
  
  try
    #// Send a lightweight ping command to the admin database
    await dbClient.db("admin").command({ ping: 1 })
    cb null,true
  catch error
    cb null,false

isConnected=@isConnected

# @doconnect

# input:
# o
# o.url
# o.db
# o.collection

# output:
# o.clientObj
# o.dbObj
# o.collectionObj
# o
@doconnect=(o,cb)->
  log o
  keepO=keepO||{}
  isConnected o.clientObj||keepO.clientObj,(e,r)->
    if o.reconnect||(!r)
      mongodb.connect o.url,{useUnifiedTopology: true},(e, client)->
        db=client.db(o.db)
        o.clientObj=client
        o.dbObj=db
        if o.collection
          collection=db.collection(o.collection)
          o.collectionObj=collection
        cb e,o
    else
      cb e,o

doconnect=@doconnect

# @find
# [o.collectionObj]
# o.key

# docs

@find=(o,cb)->
  doconnect o,(e,o)->
    collection=o.collectionObj||keepO.collectionObj
    if (o&&o.key&&o.key._id)
      o.key._id=new ObjectID(o.key._id)
    collection.find(o.key).toArray (e,docs)->
      cb(e,docs)

# @create
#input
# [o.collectionObj]
# o.data

#output
# o.data._id
# o.data.enabled
# o.data.updateTime
# o.data.createTime
@create=(o,cb)->
  doconnect o,(e,o)->
    collection=o.collectionObj||keepO.collectionObj
    o.data.updateTime=new Date()
    o.data.createTime=new Date()
    o.data._id=new ObjectID()
    o.data.enabled=true
    delete o.data.id
    that.find o,(e,docs)->
      if docs.length==0
        collection.insertOne o.data,(e,r)->
          cb e,r.ops
      else
        cb null,[]

@upsert=(o,cb)->
  doconnect o,(e,o)->
    collection=o.collectionObj
    o.data.updateTime=new Date()
    if (o&&o.key&&o.key._id)
      o.key._id=new ObjectID(o.key._id)
    if (o&&o.data&&o.data._id)
      delete o.data._id
    collection.updateMany o.key,
      $set:o.data
    ,
      upsert:true
    ,(e,r)->
      if e
        log e
      collection.find(o.data).toArray (e,docs)->
        if e
          log e
        cb e,docs

upsert=@upsert

@update=(o,cb)->
  doconnect o,(e,o)->
    collection=o.collectionObj||keepO.collectionObj
    o.data.updateTime=new Date()
    if (o&&o.key&&o.key._id)
      o.key._id=new ObjectID(o.key._id)
    if (o&&o.data&&o.data._id)
      delete o.data._id
    collection.updateMany o.key,
      $set:o.data
    ,
      upsert:false
    ,(e,r)->
      collection.find(o.data).toArray cb

update=@update

@disable=(o,cb)->
  o.data={}
  o.data.enabled=false
  o.data.updateTime=new Date()
  upsert(o,cb)

@delete=(o,cb)->
  doconnect o,(e,o)->
    collection=o.collectionObj||keepO.collectionObj
    if (o&&o.key&&o.key._id)
      o.key._id=new ObjectID(o.key._id)
    that.find o,(e,docs)->
      collection.deleteMany o.key,(e,r)->
        result=r.result
        result.docs=docs
        cb e,result
        #o.clientObj.close()

@sql=(o,cb)->
  doconnect o,(e,o)->
    try
      console.log o
      result=await o.dbObj.command(JSON.parse(o.SQL))
      cb null,result
    catch error
      cb error

mongolib=this
keepO=null
@appHandler=(app)->
  
  app.post "/mongo/connect",(req,res)->
    o=req.body||keepO
    mongolib.doconnect o,(e,o)->
      if e
        log e
        res.send 404,e.Message
        keepO=o
      else 
        res.send 200,"OK"
  
  app.post "/mongo/index",(req,res)->
    o=req.body||keepO
    mongolib.index o,(e,o)->
      if e
        log e
        res.send 404,e.Message
      else 
        res.send 200,"OK"
  
  app.post "/mongo/create",(req,res)->
    o=req.body||keepO
    mongolib.create o,(e,o)->
      if e
        log e
        res.send 404,e.Message
      else
        res.send 200,"OK"
  
  app.post "/mongo/read",(req,res)->
    o=req.body||keepO
    log o
    mongolib.find o,(e,docs)->
      if e
        log e
        res.send 404,e.Message
      else
        log docs
        res.send 200,JSON.stringify(docs)
  
  app.post "/mongo/sql",(req,res)->
    o=req.body||keepO
    log o
    mongolib.sql o,(e,docs)->
      if e
        log e
        res.send 404,e.Message
      else
        log docs
        res.send 200,JSON.stringify(docs)

  app.post "/mongo/update",(req,res)->
    o=req.body||keepO
    mongolib.update o,(e,r)->
      if e
        log e
        res.send 404,e.Message
      else
        res.send 200,JSON.stringify(r)
  
  app.post "/mongo/disable",(req,res)->
    o=req.body||keepO
    mongolib.disable o,(e,o)->
      if e
        log e
        res.send 404,e.Message
      else
        res.send 200,"OK"
  
  app.post "/mongo/delete",(req,res)->
    o=req.body||keepO
    mongolib.delete o,(e,o)->
      if e
        log e
        res.send 404,e.Message
      else
        res.send 200,"OK"
  
  app.post "/mongo/upsert",(req,res)->
    o=req.body||keepO
    mongolib.upsert o,(e,o)->
      if e
        log e
        res.send 404,e.Message
      else
        res.send 200,"OK"
  return app