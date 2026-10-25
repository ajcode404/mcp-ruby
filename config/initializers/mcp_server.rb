require "mcp"

Rails.application.config.to_prepare do
  # 1. Instantiate your MCP server with your tools
  store_mcp_server = MCP::Server.new(
    name: "rails_store_mcp",
    version: "1.0.0",
    tools: [ListProductsTool]
  )

  # 2. Wrap it with StreamableHTTPTransport
  # Note: Ensure you use an up-to-date 'mcp' gem version (> 0.23.0) for security fixes regarding session/memory management.
  $mcp_transport = MCP::Server::Transports::StreamableHTTPTransport.new(
    store_mcp_server,
    stateless: false # or true depending on your deployment architecture
  )
end