module LogMailHelper
  def severity_color(count, warning:, error:)
    return "text-error-light" if count > error
    count > warning ? "text-warning" : "text-white"
  end
end
