"
I am the MCP based agent: I post a JSON-RPC tools/call request to a configurable endpoint carrying the document diff plus the known entities index, then parse the structured answer into a LogosAgentProposal. The HTTP send is injectable (sendBlock) so tests never touch the network; my synchronous flag decides whether the save pipeline runs inline or forked.
"
Class {
	#name : 'LogosMcpAgent',
	#superclass : 'LogosAgent',
	#instVars : [
		'endpoint',
		'apiKey',
		'toolName',
		'synchronous',
		'sendBlock',
		'lastRawAnswer'
	],
	#category : 'Logos-Agent',
	#package : 'Logos',
	#tag : 'Agent'
}

{ #category : 'accessing' }
LogosMcpAgent >> apiKey [

	^ apiKey

]

{ #category : 'accessing' }
LogosMcpAgent >> apiKey: aString [
	apiKey := aString

]

{ #category : 'protocol' }
LogosMcpAgent >> buildArgumentsFor: aLogosDocumentChangeRequest [

	^ Dictionary new
		at: #kind put: (aLogosDocumentChangeRequest kind printString);
		at: #name put: (aLogosDocumentChangeRequest entityTitleOrName);
		at: #previousText put: (aLogosDocumentChangeRequest oldContent);
		at: #newText put: (aLogosDocumentChangeRequest newContent);
		at: #knownCharacters put: (aLogosDocumentChangeRequest book characters collect: [ :eachCharacter | eachCharacter name ] as: Array);
		at: #knownEpisodes put: (aLogosDocumentChangeRequest book episodes collect: [ :eachEpisode | eachEpisode title ] as: Array);
		at: #instruction put: self instructionText;
		yourself

]

{ #category : 'protocol' }
LogosMcpAgent >> buildPayloadFor: aLogosDocumentChangeRequest [

	^ STONJSON toString: (Dictionary new
		at: #jsonrpc put: '2.0';
		at: #id put: 1;
		at: #method put: 'tools/call';
		at: #params put: (Dictionary new
			at: #name put: self toolName;
			at: #arguments put: (self buildArgumentsFor: aLogosDocumentChangeRequest);
			yourself);
		yourself)

]

{ #category : 'protocol' }
LogosMcpAgent >> documentChanges: aLogosDocumentChangeRequest [
	                                                                                     "Send the document change request through MCP and turn the answer into a proposal."

	                                                                                     | rawAnswer parsedDictionary |
	                                                                                     rawAnswer := self sendRequest:
		                                                                                                  (self buildPayloadFor:
			                                                                                                   aLogosDocumentChangeRequest).
	                                                                                     lastRawAnswer := rawAnswer.
	                                                                                     rawAnswer ifNil: [ ^ nil ].
	                                                                                     parsedDictionary := self extractJsonFrom:
		                                                                                                         rawAnswer.
	                                                                                     parsedDictionary ifNil: [ ^ nil ].
	                                                                                     ^ LogosAgentProposal forDictionary:
		                                                                                       parsedDictionary
]

{ #category : 'accessing' }
LogosMcpAgent >> endpoint [

	^ endpoint

]

{ #category : 'accessing' }
LogosMcpAgent >> endpoint: aString [
	endpoint := aString

]

{ #category : 'protocol' }
LogosMcpAgent >> extractJsonFrom: aString [
	"Extract the first JSON object found in the answer body."

	| start end jsonText |
	start := aString indexOf: ${.
	end := aString lastIndexOf: $}.
	(start isZero or: [ end isZero or: [ end < start ] ])
		ifTrue: [ ^ nil ].
	jsonText := aString copyFrom: start to: end.
	[ ^ STONJSON fromString: jsonText ] on: Error do: [ :e | ^ nil ]

]

{ #category : 'initialization' }
LogosMcpAgent >> initialize [

	super initialize.
	toolName := 'analyze_document'.
	apiKey := ''.
	synchronous := false.
	lastRawAnswer := nil

]

{ #category : 'protocol' }
LogosMcpAgent >> instructionText [

	^ 'Analiza el siguiente cambio de un documento del libro. Solo importa la informacion nueva presente en newText respecto de previousText. Con esa informacion decide si revela datos sobre algun personaje o episodio conocido (o la aparicion de uno nuevo). Responde exclusivamente con un objeto JSON, sin texto adicional ni bloques de codigo, con la estructura: characterProposals: lista de {mode: create o update, name: nombre del personaje, fields: {birthDate, birthPlace, deathDate, deathPlace, styles: lista, knownMasters: lista de nombres}, contentAddition: texto a agregar a su biografia}; episodeProposals: lista de {mode: create o update, name: titulo del episodio, fields: {date, place, context, impact, participants: lista de nombres}, contentAddition: texto a agregar a su narracion}. Devuelve las listas vacias si no hay nada relevante.'

]

{ #category : 'protocol' }
LogosMcpAgent >> isAsynchronous [

	^ synchronous not

]

{ #category : 'accessing' }
LogosMcpAgent >> lastRawAnswer [

	^ lastRawAnswer

]

{ #category : 'protocol' }
LogosMcpAgent >> realSendRequest: aJsonString [

	| client |
	client := ZnClient new.
	client
		url: endpoint asZnUrl;
		headerAt: 'Authorization' put: 'Bearer ' , apiKey;
		headerAt: 'Content-Type' put: 'application/json';
		contents: aJsonString;
		post.
	^ client contents

]

{ #category : 'accessing' }
LogosMcpAgent >> sendBlock [

	^ sendBlock

]

{ #category : 'accessing' }
LogosMcpAgent >> sendBlock: aBlock [
	sendBlock := aBlock

]

{ #category : 'protocol' }
LogosMcpAgent >> sendRequest: aJsonString [

	sendBlock ifNotNil: [ ^ sendBlock value: aJsonString ].
	^ self realSendRequest: aJsonString

]

{ #category : 'accessing' }
LogosMcpAgent >> synchronous [

	^ synchronous

]

{ #category : 'accessing' }
LogosMcpAgent >> synchronous: aBoolean [
	synchronous := aBoolean

]

{ #category : 'accessing' }
LogosMcpAgent >> toolName [

	^ toolName

]

{ #category : 'accessing' }
LogosMcpAgent >> toolName: aString [
	toolName := aString

]
