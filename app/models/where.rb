class Where < Data.define(:location)
  def exceptional?
    false
  end

  def inspect
    "#{self.class}(#{location})"
  end

  def to_s
    location.to_s
  end
end
