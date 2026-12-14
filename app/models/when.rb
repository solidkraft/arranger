class When < Data.define(:starts_at)
  def exceptional?
    false
  end

  # The span of time taken by something starting now and lasting +minutes+.
  def lasting(minutes)
    starts_at...(starts_at + minutes * 60)
  end

  def inspect
    "#{self.class}(#{self})"
  end

  def to_s
    starts_at.iso8601
  end
end
