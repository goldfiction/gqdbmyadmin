app=require './../nedblib.coffee'
db=app.createDB()
log=console.log
db.find {},(err,docs)->
  if err
    log err
  else
    log JSON.stringify(docs,null,2)