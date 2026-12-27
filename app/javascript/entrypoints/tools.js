// Entry point for the free tools on marketing pages (/tools/...). Kept apart
// from entrypoints/application.js so these pages load only their own controller.
import { Application } from "@hotwired/stimulus"
import MockInterviewController from "../tools/mock_interview_controller"

const application = Application.start()
application.register("mock-interview", MockInterviewController)
