module Api
  module V1
    class EventsController < ApplicationController
      def create
        case result = event_process.submitted
        when Event
          render json: EventSerializer.new(result).serializable_hash, status: 201
        else
          render json: { errors: [{ detail: result.reason }] }, status: 422
        end
      end

      private

      def event_process
        EventProcess.new(
          event_id: event_params[:event_id],
          starts_at: event_params[:starts_at],
          invitees: event_params[:invitees],
          calendar: calendar,
          event_types: event_types
        )
      end

      # Nothing is persisted yet, so every request gets a fresh calendar and
      # params[:calendar_id] and params[:event_type_ids] have nothing to look up.
      def calendar
        Calendar.new(
          account: Account.new(name: "Name", email: "email@email.com"),
          organization: Organization.new(name: "Default", bio: "...", location: "Location")
        )
      end

      def event_types
        []
      end

      def event_params
        params.require(:event).permit(:event_id, :starts_at, invitees: %i[name email])
      end
    end
  end
end
