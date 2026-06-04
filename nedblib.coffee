Datastore = require 'nedb'
log=console.log
djson=require 'dirty-json'
db=null

fixJSON = (data)->
  validJSON = data.replace(/(\s*?{\s*?|\s*?,\s*?)(['"])?([a-zA-Z0-9]+)(['"])?:/g, '$1"$3":')
  return validJSON

@createDB=(path)->
  db = new Datastore { filename: (path||'./db/nedb.json'), autoload: true }
  db.persistence.setAutocompactionInterval 120000
  log("nedb loaded...")
  return db

@getDB=()->
  return db

cleanStr=(str)->
  return str.trim().toLowerCase()

@handler=()->
  return (req,res,next)->
    method=cleanStr req.method
    if method=="get"
      db.find req.body.query,(err,docs)->
        if err
          log err
          res.send 403,"Server error."
        else
          res.send 200,docs
    if method=="find"
      db.find req.body.query,(err,docs)->
        if err
          log err
          res.send 403,"Server error."
        else
          res.send 200,docs    
    else if method=="head"
      db.count req.body.query,(err,count)->
        if err
          log err
          res.send 403,"Server error."
        else
          res.send 200,count
    
    else if method=="post"
      #console.log req.body.query
      db.insert req.body.query,(err,result)->
        if err
          log err
          res.send 403,err.message
        else
          res.send 200,result
    
    else if method=="upsert"||method=="patch"
      db.update JSON.parse(req.body.query.find),JSON.parse(req.body.query.data),{upsert:true},(err,num,upsert)->
        if err
          log err
          res.send 403,err.message
        else
          res.send 200,"OK"
        
    else if method=="all"||method=="put"||method=="update"  #use put to do entire doc, use patch to update
      db.update JSON.parse(req.body.query.find),JSON.parse(req.body.query.data),{multi:true},(err,result)->
        if err
          log err
          res.send 403,err.message
        else
          res.send 200,"OK"
          
    else if method=="delete"||method=="remove"||method=="del"
      try
        db.remove req.body.query,{multi:(!!req.body.multi)},(err,num)->
          log num
          if err
            log err
            res.send 403,"Server error."
          else
            db.persistence.compactDatafile();
            res.send 200,num
      catch e
        log e
    
    else if method=="index"
      db.ensureIndex {fieldName:JSON.parse(req.body.query.field)},(err)->
        if err
          log err
          res.send 403,"Server error."
        else
          res.send 200,"OK"
    
    else if method=="uniqueindex"
      db.ensureIndex {fieldName:JSON.parse(req.body.query.field),unique:true,sparse:true},(err)->
        if err
          log err
          res.send 403,"Server error."
        else
          res.send 200,"OK"
    
    else if method=="opt" # other operations
      if !!opt
        opt req,res,next,db
      else
        next req,res
    else
      next req,res

@findHandle=(req,res)->
  try
    #log req.body.find
    db.find JSON.parse(req.body.find),(err,docs)->
      if err
        log err
        res.send 403,err.message
      else
        log docs
        res.send 200,JSON.stringify(docs)
  catch e
    log e

@indexHandle=(req,res)->
  try
    db.ensureIndex {fieldName:req.body.query.field},(err,msg)->
      log msg
      if err
        log err
        res.send 403,err.message
      else
        res.send 200,"OK"
  catch e
    log e

@uniqueIndexHandle=(req,res)->
  try
    db.ensureIndex {fieldName:req.body.query.field,unique:true,sparse:true},(err,msg)->
      if err
        log err.message
        res.send 403,err.message
      else
        res.send 200,"OK"     
  catch e
    log e

nedblib=this
@appHandler=(app)->
  app.post "/nedb/connect",(req,res)->
    db=nedblib.createDB(req.body.path)
    res.send 200,"OK"
  app.post "/nedb/index",nedblib.indexHandle
  app.post "/nedb/uniqueindex",nedblib.uniqueIndexHandle
  app.post "/nedbfind",nedblib.findHandle
  app.all "/nedbopt",nedblib.handler()
  return app