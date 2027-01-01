# Free tools anyone can use with no account. Each one leads to posting a search.
class ToolsController < ApplicationController
  layout "marketing"

  # /tools/mock-interview?type=coding&q=<question id>. The question lives in the
  # URL so both partners can open the same one. q=random picks one of the chosen
  # type (and level, if given) and redirects to its own URL. With JavaScript the
  # page swaps questions in place; these links are the fallback.
  def mock_interview
    @type = MockInterviewKit.type(params[:type]) || MockInterviewKit.types.first
    @level = @type.levels.find { |level| level.casecmp?(params[:level].to_s) }

    if params[:q] == "random"
      pool = @type.questions.select { |question| @level.nil? || question.level == @level }
      pick = (pool.map(&:id) - [params[:not]]).sample || pool.first.id
      return redirect_to mock_interview_tool_path(q: pick, level: @level&.downcase, anchor: "kit")
    end

    @question = MockInterviewKit.question(params[:q])
    return unless @question

    @type = MockInterviewKit.type(@question.type)
    @level = @type.levels.find { |level| level.casecmp?(params[:level].to_s) }
  end

  # /tools/interview-feedback?type=coding. Every type is on the page; with
  # JavaScript the tabs switch in place and the feedback builds up as you answer.
  def interview_feedback
    @type = InterviewFeedback.type(params[:type]) || InterviewFeedback.types.first
  end
end
