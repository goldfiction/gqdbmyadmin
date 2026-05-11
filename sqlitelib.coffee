DB = require 'better-sqlite3'
log=console.log

@createDB=(path,optionsIn)->
  options=optionsIn||{}
  db=DB path||'./db/sqlite.db',options
  return db

@insertCats=(db,data,cb)->
  try
    db.exec "CREATE TABLE cats (name TEXT, age INTEGER)"
  catch e
    #console.log e
  insert=db.prepare 'INSERT INTO cats (name, age) VALUES (?, ?)'
  insertMany = (cats)->
    for cat in cats
        #console.log cat
        insert.run cat.name,cat.age

  insertMany data
  console.log "data inserted..."
  cb()

@queryCats=(db,cb)->
  stmt = db.prepare 'SELECT * FROM cats'
  cats = stmt.all()
  #console.log cats
  for cat in cats
    console.log cat.name+"//"+cat.age
  cb null,cats

@cleanDB=(db,cb)->
  try
    db.exec "DELETE FROM cats"
    cb()
  catch e
    console.log e
    cb e

@exec=(db,sql,cb)->
  try
    stmt=db.exec sql
    cb null,stmt
  catch e
    console.log e
    cb e

@listTables=(db,cb)->
  try
    tables = db.prepare("SELECT name FROM sqlite_master WHERE type='table'").all()
    log tables
    cb(null,tables)
  catch e
    log e
    cb e

@find=(db,table,cb)->
  try
    data = db.prepare('SELECT * FROM '+table).all()
    cb null,JSON.stringify(data)
  catch e
    log e
    cb e

@insertBulk=(db,sql,data,cb)->
  #const users = [
  #  { name: 'Charlie', age: 22 },
  #  { name: 'Diana', age: 28 },
  #];
  #insertMany = db.transaction (data)->
  #  for item of data
  #    insertNamed.run item
  #insertMany cats
  try
    console.log sql
    console.log data
    stmt = db.prepare(sql);
    for entry of data
        info = stmt.run(entry);
        log info.changes
    cb()
  catch e
    log e
    cb e
# INSERT INTO cats VALUES(?,?)
# data=
# [{"cat1",10}]
