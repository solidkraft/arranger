module Api
  module V1
    class EventsController < ApplicationController
      def create
        return render_error("Calendar not found", 404) unless calendar
        return render_event(existing_event, 200) if existing_event
        return render_error("Event type is not offered by this calendar", 422) if event_types.include?(nil)

        case result = event_process.submitted
        when Event
          calendars.add_event(calendar, result)
          render_event(result, 201)
        else
          render_error(result.reason, 422)
        end
      rescue Calendar::Overlap
        render_error("Time is not available", 422)
      end

      private

      def event_process
        EventProcess.new(
          event_id: event_params[:event_id],
          starts_at: event_params[:starts_at],
          invitees: invitees,
          calendar: calendar,
          event_types: event_types
        )
      end

      def calendars
        @calendars ||= CalendarRepository.new
      end

      def calendar
        return @calendar if defined?(@calendar)

        @calendar = calendars.find(params[:calendar_id])
      end

      # The client chooses the event id, so sending the same event again
      # answers with the one already scheduled instead of scheduling another.
      def existing_event
        @existing_event ||= calendar.event(event_params[:event_id])
      end

      def event_types
        @event_types ||= Array(params[:event_type_ids]).map { |id| calendar.event_type(id) }
      end

      def invitees
        event_params[:invitees]&.map do |invitee|
          Invitee.new(name: invitee[:name], email: invitee[:email])
        end
      end

      def event_params
        params.require(:event).permit(:event_id, :starts_at, invitees: %i[name email])
      end

      def render_event(event, status)
        render json: EventSerializer.new(event).serializable_hash, status: status
      end

      def render_error(detail, status)
        render json: { errors: [{ detail: detail }] }, status: status
      end
    end
  end
end
