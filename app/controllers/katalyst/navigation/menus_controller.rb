# frozen_string_literal: true

module Katalyst
  module Navigation
    class MenusController < Katalyst::Navigation.config.base_controller.constantize
      helper Katalyst::Tables::Frontend

      def index
        collection = Katalyst::Tables::Collection::Base.new(sorting: :title).with_params(params).apply(Menu.all)

        respond_to do |format|
          format.html { render locals: { collection: } }
        end
      end

      def show
        menu   = Menu.find(params.expect(:id))
        editor = Katalyst::Navigation::EditorComponent.new(menu:)

        respond_to do |format|
          format.html { render locals: { menu:, editor: } }
        end
      end

      def new
        menu   = Menu.new
        editor = Katalyst::Navigation::EditorComponent.new(menu:)

        respond_to do |format|
          format.html { render locals: { menu:, editor: } }
        end
      end

      def edit
        menu   = Menu.find(params.expect(:id))
        editor = Katalyst::Navigation::EditorComponent.new(menu:)

        respond_to do |format|
          format.html { render locals: { menu:, editor: } }
        end
      end

      def create
        @menu  = Menu.new(menu_params)
        editor = Katalyst::Navigation::EditorComponent.new(menu: @menu)

        if @menu.save
          @menu.build_draft_version
          @menu.save!
          redirect_to @menu, status: :see_other
        else
          respond_to do |format|
            format.html { render :new, locals: { menu: @menu, editor: }, status: :unprocessable_content }
          end
        end
      end

      # PATCH /admins/navigation_menus/:slug
      def update
        menu   = Menu.find(params.expect(:id))
        editor = Katalyst::Navigation::EditorComponent.new(menu:)

        menu.attributes = menu_params

        unless menu.valid?
          return respond_to do |format|
            format.turbo_stream { render editor.errors, status: :unprocessable_content }
          end
        end

        case params[:commit]
        when "publish"
          menu.save!
          menu.publish!
        when "save"
          menu.save!
        when "revert"
          menu.revert!
        end
        redirect_to menu, status: :see_other
      end

      def destroy
        menu = Menu.find(params.expect(:id))

        menu.destroy!

        redirect_to action: :index, status: :see_other
      end

      private

      def menu_params
        return {} if params[:menu].blank?

        params.expect(menu: [:title, :slug, :depth, { items_attributes: [%i[id index depth]] }])
      end
    end
  end
end
