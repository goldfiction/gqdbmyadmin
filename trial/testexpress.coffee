process.env['NODE_TLS_REJECT_UNAUTHORIZED'] = '1'

gqexpress=require 'gqexpress'

user=""
try
  user=require './../user.js'
  user=user._from
catch e
  user=
    user:""
    password:""

startserver=()->
  gqexpress.startServer  # invoke start server like this
    set:(app,o)->  # override set object like this
      app.set "doing","test"
      return app  # kindly return app back to startServer with app.sets
    use:(app,o)->  # override use object like this
      app.get "/",(req,res)->
        res.render "index",  # you can render jade in /views folder like this
          title:"gqdbmyadmin"  # meta info passed to jade and render using #{title}
      return app  # kindly return app back to startServer with app.gets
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
    #console.log o.message
    #console.log process.env
    #console.log " All done!"  # if you see this, then the server is running correctly

startserver()