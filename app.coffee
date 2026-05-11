process.env['NODE_TLS_REJECT_UNAUTHORIZED'] = '1'

gqexpress=require 'gqexpress'
nedblib=require './nedblib.coffee'
sqlitelib=require './sqlitelib.coffee'

user=""
db=null
try
  user=require './user.js'
  user=user._from
catch e
  user=
    user:""
    password:""

startserver=()->
  pageAttr=
    title:"gqdbmyadmin"  # meta info passed to jade and render using #{title}
  gqexpress.startServer  # invoke start server like this
    set:(app,o)->  # override set object like this
      app.set "doing","test"
      return app  # kindly return app back to startServer with app.sets
    use:(app,o)->
      app.use (err, req, res, next)->
        if err
          res.render "error404",pageAttr
        else
          next()
      app.post "/nedb/connect",(req,res)->
        db=nedblib.createDB(req.body.path)
        res.send 200,"OK"
      app.post "/nedb/index",nedblib.indexHandle
      app.post "/nedb/uniqueindex",nedblib.uniqueIndexHandle
      app.post "/nedbfind",nedblib.findHandle
      app.all "/nedbopt",nedblib.handler()
      app.post "/sqlite/connect",(req,res)->
        db=sqlitelib.createDB(req.body.path)
        res.send 200,"OK"
      app.post "/sqlite/insert",(req,res)->
        result=sqlitelib.insertBulk db,req.body.data.sql,req.body.data.data,(e,r)->
          if e
            console.log e
            res.send 403,"System Error."
          else 
            res.send 200,"OK"
      app.post "/sqlite/find",(req,res)->
        result=sqlitelib.find db,req.body.table,(e,r)->
          if e
            console.log e
            res.send 403,"System Error."
          else 
            res.send 200,r
      app.post "/sqlite/exec",(req,res)->
        result=sqlitelib.exec db,req.body.query,(e,r)->
          if e
            console.log e
            res.send 403,"System Error."
          else 
            res.send 200,"OK"
      app.post "/sqlite/tables",(req,res)->
        sqlitelib.listTables db,(e,r)->
          if e
            console.log e
            res.send 403,"System Error."
          else 
            res.send 200,r          
      app.get "/jade",(req,res)->
        res.render req.query.page,pageAttr
      app.get "/",(req,res)->
        res.render "index",pageAttr
      return app
    config:
      server:
        port:8050
        sslport:18443
        forceSecure:false
      basicauth:
        users:
          admin:"password"
      emailserver:
        user:user.user
        password:user.password
  ,(e,o)->

startserver()