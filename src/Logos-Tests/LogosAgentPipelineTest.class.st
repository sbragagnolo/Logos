"
I test the save pipeline round trip: the editor hands the diff to the configured agent, the proposal is applied on the book and every touched entity is flushed to disk.
"
Class {
	#name : 'LogosAgentPipelineTest',
	#superclass : 'TestCase',
	#instVars : [
		'view',
		'book',
		'stubAgent'
	],
	#category : 'Logos-Tests-Agent',
	#package : 'Logos-Tests',
	#tag : 'Agent'
}

{ #category : 'running' }
LogosAgentPipelineTest >> setUp [

	super setUp.
	book := LogosBook newWutan.
	view := LogosEditorView basicNew.
	view initialize.
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book)

]

{ #category : 'tests' }
LogosAgentPipelineTest >> testNullAgentInvokedWithDiffOnSave [

	| nullAgent |
	nullAgent := LogosNullAgent new.
	view agent: nullAgent.
	view editorPresenter text: 'biografia reescrita desde el editor.'.
	self assert: (view saveFrom: view editorPresenter text).
	self assert: (nullAgent invocations size) equals: 1.
	self assert: (nullAgent invocations first entity) == (book characters first).
	self assert: (nullAgent invocations first oldContent) equals: ''

]

{ #category : 'tests' }
LogosAgentPipelineTest >> testPipelineAppliesProposalAndFlushesEntities [

	| storeRoot |
	stubAgent := LogosStubAgent new.
	stubAgent cannedProposal: (LogosAgentProposal forDictionary: (Dictionary new
		at: #characterProposals put: { (Dictionary new
			at: 'mode' put: 'update';
			at: 'name' put: 'Li Shuwen';
			at: 'fields' put: (Dictionary new yourself);
			at: 'contentAddition' put: 'Se revela el nombre de su primer maestro.' ;
			yourself).
		(Dictionary new
			at: 'mode' put: 'create';
			at: 'name' put: 'Liu Er';
			at: 'fields' put: (Dictionary new at: 'birthDate' put: '1900' yourself);
			at: 'contentAddition' put: 'Aparece en la crónica.' ;
			yourself) };
		at: #episodeProposals put: #(  );
		yourself)).
	view agent: stubAgent.
	storeRoot := (FileLocator temp / 'logos-agent-pipeline-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		view editorPresenter text: 'biografia reescrita desde el editor.'.
		self assert: (view saveFrom: view editorPresenter text).
		self assert: ((book characters first) biography endsWith: 'Se revela el nombre de su primer maestro.').
		self
			assert: (((storeRoot / 'characters' / '01-li-shuwen' / 'character.li-shuwen.md') readStreamDo: [ :eachStream | eachStream contents ]) includesSubstring: 'Se revela el nombre de su primer maestro.');
			assert: (storeRoot / 'characters' / '03-liu-er' / 'character.liu-er.ston') exists.
		self assert: (stubAgent invocations size) equals: 1 ]
		ensure: [ storeRoot ensureDeleteAll ]

]

{ #category : 'tests' }
LogosAgentPipelineTest >> testSaveWithoutAgentSkipsPipeline [

	view agent: nil.
	view editorPresenter text: 'texto sin agente configurado.'.
	self assert: (view saveFrom: view editorPresenter text).
	self assert: (book characters first biography) equals: 'texto sin agente configurado.'

]
