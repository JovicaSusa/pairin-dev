namespace :weekly_edition do
  desc "Send the Friday Learned & hard parts ask. Reports only, unless APPLY=1. TEST_EMAIL=you@example.com sends one copy. LIMIT=n sends a batch."
  task send_ask: :environment do
    task = WeeklyEdition::SendAsk.new

    if (email = ENV["TEST_EMAIL"].presence)
      user = User.find_by(email:) || abort("No user with the email #{email}")
      # Sent now rather than queued, so it arrives without a jobs worker and any error shows here.
      WeeklyEditionMailer.with(user:).ask.deliver_now
      puts "Sent a test copy to #{email}. Nobody is marked as sent."
      next
    end

    limit = ENV["LIMIT"].presence&.then do |value|
      number = Integer(value, exception: false)
      abort "LIMIT must be a whole number above 0, not #{value}" unless number&.positive?
      number
    end

    puts "Will receive it:      #{task.recipients.count}"
    puts "This batch:           #{[ limit, task.recipients.count ].min}" if limit
    puts "Already sent to (last #{WeeklyEdition::SendAsk::RESEND_AFTER.inspect}): #{task.sent_this_week_count}"

    if ENV["APPLY"] == "1"
      task.send_all(limit:)
      puts "\nQueued. Sent to this week: #{task.sent_this_week_count}"
      puts "Still to send: #{task.recipients.count}"
    else
      puts "\nNothing sent. Add APPLY=1 to send."
    end
  end
end
