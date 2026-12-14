# The outcome of an EventProcess that could not schedule its event.
class Rejection < Data.define(:reason)
end
