# Public landing pages, one per kind of partner search (#281).
class KindPagesController < ApplicationController
  layout "marketing"

  def show
    @page = KindPage.new(params.require(:kind))
  end
end
