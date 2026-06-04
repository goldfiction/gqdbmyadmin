process.env["NODE_TLS_REJECT_UNAUTHORIZED"] = "1"

gqexpress=require "gqexpress"
nedblib=require "./nedblib.coffee"
sqlitelib=require "./sqlitelib.coffee"
mongolib=require "./mongolib.coffee"
mysqllib=require "./mysqllib.coffee"

that=this

user=null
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
          console.log err
          res.render "error404",pageAttr
        else
          next()
      app=nedblib.appHandler app
      app=sqlitelib.appHandler app
      app=mongolib.appHandler app
      app=mysqllib.appHandler app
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