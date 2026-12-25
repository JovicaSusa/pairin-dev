# Free tools anyone can use with no account. Each one leads to posting a search.
class ToolsController < ApplicationController
  layout "marketing"

  # /tools/mock-interview?type=coding&q=<question id>. The question lives in the
  # URL so both partners can open the same one. q=random picks one of the chosen
  # type and redirects to its own URL, so it works without JavaScript too.
  def mock_interview
    @type = MockInterviewKit.type(params[:type]) || MockInterviewKit.types.first

    if params[:q] == "random"
      pick = (@type.questions.map(&:id) - [params[:not]]).sample
      return redirect_to mock_interview_tool_path(q: pick)
    end

    @question = MockInterviewKit.question(params[:q])
    @type = MockInterviewKit.type(@question.type) if @question
  end
end
