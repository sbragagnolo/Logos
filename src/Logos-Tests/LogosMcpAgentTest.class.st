"
I test the MCP agent without network: the JSON-RPC payload construction, the extraction of the JSON proposal from a tools/call response, and the null answer for garbage responses.
"
Class {
	#name : 'LogosMcpAgentTest',
	#superclass : 'TestCase',
	#instVars : [
		'agent',
		'book',
		'request',
		'captured'
	],
	#category : 'Logos-Tests-Agent',
	#package : 'Logos-Tests',
	#tag : 'Agent'
}

{ #category : 'running' }
LogosMcpAgentTest >> setUp [

	super setUp.
	book := LogosBook newWutan.
	request := (LogosDocumentChangeRequest new
		entity: (book characters first);
		book: book;
		oldContent: 'ANTERIOR';
		newContent: 'NUEVO';
		yourself).
	agent := LogosMcpAgent new.
	agent endpoint: 'http://localhost:9999/mcp'.
	agent toolName: 'analyzer_test'

]

{ #category : 'tests' }
LogosMcpAgentTest >> testGarbageAnswerYieldsNil [

	agent sendBlock: [ :eachPayload | '<<no hubo respuesta valida>>' ].
	self assert: (agent documentChanges: request) isNil.
	self assert: (agent lastRawAnswer) equals: '<<no hubo respuesta valida>>'

]

{ #category : 'tests' }
LogosMcpAgentTest >> testPayloadCarriesDiffAndEntityIndex [

	captured := nil.
	agent sendBlock: [ :eachPayload | captured := eachPayload. 'no-op' ].
	agent documentChanges: request.
	self
		assert: (captured includesSubstring: 'tools/call');
		assert: (captured includesSubstring: 'previousText');
		assert: (captured includesSubstring: 'ANTERIOR');
		assert: (captured includesSubstring: 'NUEVO');
		assert: (captured includesSubstring: 'Li Shuwen');
		assert: (agent lastRawAnswer) equals: 'no-op'

]
