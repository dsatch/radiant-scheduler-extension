module RadiantScheduler
  class Engine < ::Rails::Engine
    # The concerns in app/models/concerns and app/controllers/concerns, and the
    # form partial in app/views/radiant_scheduler, are picked up by Rails'
    # autoloading and view paths. Nothing is mixed in automatically: host
    # models and controllers opt in by including the concerns.
  end
end
