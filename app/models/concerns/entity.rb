# An object with identity: two entities are the same when their ids match,
# regardless of their attributes.
module Entity
  attr_reader :id

  def ==(other)
    other.class == self.class && other.id == id
  end
  alias_method :eql?, :==

  def hash
    [self.class, id].hash
  end
end
