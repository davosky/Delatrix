module LogMailHelper
  def attempts_number(jail)
    if jail.attempts.to_i > 500
      "text-center text-error-light"
    elsif jail.attempts.to_i > 100
      "text-center text-warning"
    else
      "text-center text-white"
    end
  end

  def banned_number(jail)
    if jail.banned.to_i > 100
      "text-center text-error-light"
    elsif jail.banned.to_i > 50
      "text-center text-warning"
    else
      "text-center text-white"
    end
  end
end
