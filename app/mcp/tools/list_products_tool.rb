class ListProductsTool < MCP::Tool
  description "Fetch products from the Rails store application"

  input_schema(
    properties: {
      limit: { type: "integer", description: "Number of products to fetch" }
    }
  )

  class << self
    def call(limit: 10, server_context:)
      begin
        products = Product.limit(limit).map do |p|
          { id: p.id, name: p.name }
          end
        MCP::Tool::Response.new([{ type: "text", text: products.to_json }])
      rescue StandardError => e
        # Return a structured error response that the MCP client can read
        Rails.logger.error("MCP Tool Error [list_products_tool]: #{e.message}")
        Rails.logger.error(e.backtrace.join("\n"))
        { error: e.message, backtrace: e.backtrace.first(3) }.to_json
      end
    end
  end
end