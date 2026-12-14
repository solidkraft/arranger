# +duration+ is expressed in minutes.
class What < Data.define(:circumstance, :duration, :cost)
  def exceptional?
    false
  end

  def to_s
    circumstance.to_s
  end
end
