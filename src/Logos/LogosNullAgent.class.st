"
I am the default inert agent: I record the document change requests I receive into my invocations and answer nil, so the save pipeline runs to the end without proposing model changes and without any network traffic.
"
Class {
	#name : 'LogosNullAgent',
	#superclass : 'LogosAgent',
	#instVars : [
		'invocations'
	],
	#category : 'Logos-Agent',
	#package : 'Logos',
	#tag : 'Agent'
}

{ #category : 'protocol' }
LogosNullAgent >> documentChanges: aLogosDocumentChangeRequest [

	invocations add: aLogosDocumentChangeRequest.
	^ nil

]

{ #category : 'initialization' }
LogosNullAgent >> initialize [

	super initialize.
	invocations := OrderedCollection new

]

{ #category : 'accessing' }
LogosNullAgent >> invocations [

	^ invocations

]
