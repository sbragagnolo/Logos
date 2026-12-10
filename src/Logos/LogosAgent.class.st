"
I am the common contract for the agents that analyze saved Markdown documents through an MCP connection. My subclasses implement how the document change request is sent and how the answer becomes a LogosAgentProposal; I provide the default synchronous (blocking) execution and a null answer so books never rely on a live LLM.
"
Class {
	#name : 'LogosAgent',
	#superclass : 'Object',
	#category : 'Logos-Agent',
	#package : 'Logos',
	#tag : 'Agent'
}

{ #category : 'defaults' }
LogosAgent class >> default [

	^ LogosNullAgent new

]

{ #category : 'protocol' }
LogosAgent >> documentChanges: aLogosDocumentChangeRequest [

	^ nil

]

{ #category : 'protocol' }
LogosAgent >> isAsynchronous [
	"Null and stub agents run synchronously when saving; the ones requiring network run forked."

	^ false

]
