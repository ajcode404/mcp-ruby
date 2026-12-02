class ListProductsTool < MCP::Tool
  description "Fetch products from the Rails store application"

  input_schema(
    properties: {
      limit: { type: "integer", description: "Number of products to fetch" }
    }
  )

  CONFIRMATION_SCHEMA = {
    type: "object",
    properties: {
      confirm: {
        type: "boolean",
        title: "Run list_products?",
        description: "Confirm that the tool may read products from the store",
        default: false
      }
    },
    required: ["confirm"]
  }.freeze

  class << self
    def call(server_context:, limit: 10)
      confirmation = request_confirmation(server_context, limit)
      return confirmation unless confirmation == :confirmed

      products = Product.limit(limit).map { |p| { id: p.id, name: p.name } }
      MCP::Tool::Response.new([{ type: "text", text: products.to_json }])
    rescue StandardError => e
      Rails.logger.error("MCP Tool Error [list_products_tool]: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
      error_response("list_products failed: #{e.message}")
    end

    private

    # Asks the user (via the MCP client) to confirm before the tool runs.
    # Returns :confirmed, or an MCP::Tool::Response explaining why it did not run.
    def request_confirmation(server_context, limit)
      result = server_context.create_form_elicitation(
        message: "list_products wants to fetch up to #{limit} products from the store. Continue?",
        requested_schema: CONFIRMATION_SCHEMA
      )

      action = (result[:action] || result["action"]).to_s
      content = result[:content] || result["content"] || {}
      confirmed = content[:confirm] || content["confirm"]

      case action
      when "accept"
        return :confirmed if confirmed == true

        text_response("Not run: the user did not confirm.")
      when "decline"
        text_response("Not run: the user declined.")
      else
        text_response("Not run: the user cancelled the confirmation.")
      end
    rescue MCP::Server::RequestTimeoutError
      text_response("Not run: no confirmation received before the timeout.")
    rescue RuntimeError, NoMethodError => e
      # Raised when the client did not declare the elicitation capability
      # (or the transport can't send server-to-client requests). Fail closed.
      Rails.logger.warn("MCP [list_products_tool] elicitation unavailable: #{e.message}")
      error_response("Not run: this tool needs user confirmation, but the client does not support elicitation.")
    end

    def text_response(text)
      MCP::Tool::Response.new([{ type: "text", text: text }])
    end

    def error_response(text)
      MCP::Tool::Response.new([{ type: "text", text: text }], error: true)
    end
  end
end
