"
I am a test agent: I record invocations and answer a canned LogosAgentProposal, allowing deterministic pipeline tests without network.
"
Class {
	#name : 'LogosStubAgent',
	#superclass : 'LogosAgent',
	#instVars : [
		'cannedProposal',
		'invocations'
	],
	#category : 'Logos-Tests-Agent',
	#package : 'Logos-Tests',
	#tag : 'Agent'
}

{ #category : 'accessing' }
LogosStubAgent >> cannedProposal [

	^ cannedProposal

]

{ #category : 'accessing' }
LogosStubAgent >> cannedProposal: aLogosAgentProposal [
	cannedProposal := aLogosAgentProposal

]

{ #category : 'protocol' }
LogosStubAgent >> documentChanges: aLogosDocumentChangeRequest [

	invocations add: aLogosDocumentChangeRequest.
	^ cannedProposal

]

{ #category : 'initialization' }
LogosStubAgent >> initialize [

	super initialize.
	invocations := OrderedCollection new

]

{ #category : 'accessing' }
LogosStubAgent >> invocations [

	^ invocations

]
