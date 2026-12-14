# Conversion functions for the edges of the domain. Each one accepts loose
# input and returns either its value object or an ExceptionalValue carrying
# the raw input and the reason; none of them raises on bad data.
module Conversions
  module_function

  def When(value)
    case value
    when When then value
    when Time, DateTime, ActiveSupport::TimeWithZone then When[value.to_time.utc]
    when String then When[Time.iso8601(value).utc]
    else ExceptionalValue.new(value, reason: "Unrecognized time format")
    end
  rescue ArgumentError
    ExceptionalValue.new(value, reason: "Time is not ISO 8601")
  end

  def Where(value)
    case value
    when Where then value
    when String then Where[value]
    else ExceptionalValue.new(value, reason: "Unrecognized location")
    end
  end

  def What(circumstance, duration: 0, cost: 0)
    case circumstance
    when What then circumstance
    when nil then ExceptionalValue.new(circumstance, reason: "Missing circumstance")
    else What[circumstance, duration, cost]
    end
  end

  def Who(host:, invitees:)
    if host && invitees
      Who[host, invitees]
    else
      ExceptionalValue.new(
        { host: host, invitees: invitees },
        reason: "Missing host or invitees"
      )
    end
  end
end
