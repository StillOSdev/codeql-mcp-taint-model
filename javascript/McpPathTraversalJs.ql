/**
 * @name MCP tool argument flows to a filesystem path
 * @kind path-problem
 * @problem.severity error
 * @id stillos/mcp-path-traversal-js
 * @tags security external/cwe/cwe-022
 */
import javascript
import McpSourcesJs
import semmle.javascript.security.dataflow.TaintedPathCustomizations
import DataFlow::PathGraph

class McpPathConfig extends TaintTracking::Configuration {
  McpPathConfig() { this = "McpPathConfig" }
  override predicate isSource(DataFlow::Node s) {
    s.(RemoteFlowSource).getSourceType() = mcpToolArgSourceType()
  }
  override predicate isSink(DataFlow::Node s) { s instanceof TaintedPath::Sink }
  override predicate isSanitizer(DataFlow::Node n) {
    n instanceof TaintedPath::Sanitizer
    or
    // `path.basename(x)` returns the last path component, which by definition
    // contains no separator and so cannot be `..`-anything. It is a real barrier.
    //
    // This is NOT covered by TaintedPath::Sanitizer. The stock TaintedPath query
    // gets basename right through the normalized/unnormalized FLOW LABELS in
    // TaintedPath::Configuration; a plain TaintTracking::Configuration has no
    // labels, so that knowledge is simply absent here. Measured: without this
    // clause the query reports the containment-checked handler in
    // tests/safe/path-traversal.js, and that false positive is what the
    // zero-results half of the test suite is for.
    n = DataFlow::moduleMember("path", "basename").getACall()
  }
}

from McpPathConfig cfg, DataFlow::PathNode source, DataFlow::PathNode sink
where cfg.hasFlowPath(source, sink)
select sink.getNode(), source, sink, "Path built from an $@.", source.getNode(), "MCP tool argument"
