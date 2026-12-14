class Who < Data.define(:host, :invitees)
  def exceptional?
    false
  end
end
