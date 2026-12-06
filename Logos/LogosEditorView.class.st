"
I am the panelized editor view of the Logos browser: I edit the markdown text of the selected chapter. I listen to LogosChapterSelected to load the chapter, save on the Ctrl+S internal shortcut, on the explicit submit and on the panel save request.
"
Class {
	#name : 'LogosEditorView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'editorPresenter'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'defaults' }
LogosEditorView class >> defaultPanelPosition [

	^ SpPanelPosition centerArea
]

{ #category : 'initialization' }
LogosEditorView >> connectPresenters [

	super connectPresenters.
	editorPresenter whenSubmitDo: [ :aString | self saveChapter ]
]

{ #category : 'accessing' }
LogosEditorView >> editorPresenter [

	^ editorPresenter
]

{ #category : 'events' }
LogosEditorView >> eventChapterSelected: aLogosChapterSelected [

	self model: aLogosChapterSelected chapter
]

{ #category : 'initialization' }
LogosEditorView >> initializePanelWidget: aPanelWidgetPresenter [

	super initializePanelWidget: aPanelWidgetPresenter.
	aPanelWidgetPresenter whenSaveDo: [ :ann | ann success: self saveChapter ]
]

{ #category : 'initialization' }
LogosEditorView >> initializePresenters [

	super initializePresenters.
	editorPresenter := self instantiate: SeEditorPresenter.
	editorPresenter addStyle: 'editor'.
	editorPresenter language: 'markdown'.
	self layout: (SpBoxLayout newTopToBottom
			 add: editorPresenter expand: true;
			 yourself)
]

{ #category : 'private' }
LogosEditorView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self refreshTitle
]

{ #category : 'private' }
LogosEditorView >> refreshTitle [

	model isNil ifTrue: [ ^ self ].
	self withPanelWidgetDo: [ :panel | panel title: model title ]
]

{ #category : 'initialization' }
LogosEditorView >> registerToEvents [

	super registerToEvents.
	self announcer when: LogosChapterSelected send: #eventChapterSelected: to: self
]

{ #category : 'actions' }
LogosEditorView >> saveChapter [

	model isNil ifTrue: [ ^ true ].
	model text: editorPresenter text.
	^ true
]

{ #category : 'updating' }
LogosEditorView >> updatePresenter [

	super updatePresenter.
	model isNil ifTrue: [ ^ self ].
	editorPresenter text: model text.
	self refreshTitle
]
