"
I test the headless composition of the LogosBrowser: created with newApplication:model:snapshot: against the running Pulsar, it keeps the book as its model and composes a LogosBookView bound to the book plus a LogosEditorView. These tests would also catch a regression in initializeSnapshot: that skips initializeDefaultWorkspace.
"
Class {
	#name : 'LogosBrowserTest',
	#superclass : 'TestCase',
	#instVars : [
		'browser',
		'book',
		'view',
		'agentProvider'
	],
	#category : 'Logos-Tests-Browser',
	#package : 'Logos-Tests',
	#tag : 'Browser'
}

{ #category : 'running' }
LogosBrowserTest >> setUp [

	super setUp.
	book := LogosBook newWutan.
	browser := LogosBrowser newApplication: PulsarApplication running model: book snapshot: PulsarNULLSnapshot new
]

{ #category : 'tests' }
LogosBrowserTest >> testAgentsAreDisabledByDefault [

	self deny: browser agentsEnabled
]

{ #category : 'tests' }
LogosBrowserTest >> testAgentsDisabledByDefaultDoesNotCreateProvider [

	| theChar theEditor |
	browser disableAgents.
	self deny: browser agentsEnabled.
	self assert: (browser agentProvider) isNil.
	theChar := book characters first.
	theEditor := browser findPresenterClass: LogosEditorView.
	theEditor eventChapterSelected: (LogosChapterSelected on: theChar book: book).
	theEditor saveFrom: 'texto guardado con agentes deshabilitados.'.
	self assert: (browser agentProvider) isNil.
	self assert: (theChar biography) equals: 'texto guardado con agentes deshabilitados.'

]

{ #category : 'tests' }
LogosBrowserTest >> testBookCommandSaveReachesDisk [
	browser saveBook: book.
	self assert: (book rootFolder notNil and: [ ((book rootFolder / 'characters' / '01-li-shuwen') exists) ])
		description: 'save command did not reach disk'
]

{ #category : 'tests' }
LogosBrowserTest >> testBookViewModelIsTheBook [

	self assert: (browser findPresenterClass: LogosBookView) model == book
]

{ #category : 'tests' }
LogosBrowserTest >> testBrowserComposesFourPanels [

	                                                                                     self
		                                                                                     assert:
		                                                                                     (browser presenters select: [
			                                                                                      :eachPresenter |
			                                                                                      eachPresenter class name
			                                                                                      = #SpPanelWidgetPresenter ]) size
		                                                                                     equals: 4.
	                                                                                     self
		                                                                                     assert:
			                                                                                     (browser presenters anySatisfy: [
					                                                                                      :eachPresenter |
					                                                                                      eachPresenter class = LogosBookView
						                                                                                      or: [
						                                                                                      eachPresenter class = LogosCastView
							                                                                                      or: [
							                                                                                      eachPresenter class = LogosEditorView
								                                                                                      or: [
								                                                                                      eachPresenter class = LogosSheetView ] ] ] ])
		                                                                                     equals: false
]

{ #category : 'tests' }
LogosBrowserTest >> testBrowserModelIsTheBook [

	self assert: browser model == book
]

{ #category : 'tests' }
LogosBrowserTest >> testComposesBookView [

	| view |
	view := browser findPresenterClass: LogosBookView.
	self assert: view class equals: LogosBookView
]

{ #category : 'tests' }
LogosBrowserTest >> testComposesCastView [

	| castView |
	castView := browser findPresenterClass: LogosCastView.
	self assert: castView class equals: LogosCastView.
	self assert: castView model == book

]

{ #category : 'tests' }
LogosBrowserTest >> testComposesEditorView [

	| view |
	view := browser findPresenterClass: LogosEditorView.
	self assert: view class equals: LogosEditorView
]

{ #category : 'tests' }
LogosBrowserTest >> testComposesSheetView [

	| sheetView |
	sheetView := browser findPresenterClass: LogosSheetView.
	self assert: sheetView class equals: LogosSheetView

]

{ #category : 'tests' }
LogosBrowserTest >> testEditorAndSheetPanelsMustStayOpen [

	self assert: LogosEditorView mustStayOpen.
	self assert: LogosSheetView mustStayOpen.
	self deny: LogosBookView mustStayOpen.
	self deny: LogosCastView mustStayOpen

]

{ #category : 'tests' }
LogosBrowserTest >> testEnablingAgentsLazilyCreatesProviderOnFirstSave [

	| theChar |
	browser enableAgents.
	self assert: browser agentProvider isNil description: 'before the first save there must be no provider'.
	theChar := book characters first.
	view := browser findPresenterClass: LogosEditorView.
	view eventChapterSelected: (LogosChapterSelected on: theChar book: book).
	view saveFrom: 'primer texto con agentes.'.
	self assert: browser agentProvider notNil description: 'the provider must be created on the first save'
]

{ #category : 'tests' }
LogosBrowserTest >> testOpenBookFolderLoadsAndAdoptsBook [
	| saveDir loaded freshBook |
	saveDir := ((FileLocator temp / 'logos-browser-open-tests') / (UUID new asString)) ensureCreateDirectory.
	[ LogosBook defaultBooksFolder: saveDir.
		freshBook := LogosBook newWutan.
		freshBook saveTo: saveDir.
		loaded := browser openBookFolder: saveDir.
		self assert: loaded notNil.
		self assert: ((browser findPresenterClass: LogosBookView) model) == loaded.
		self assert: ((browser findPresenterClass: LogosCastView) model) == loaded ]
		ensure: [ saveDir ensureDeleteAll. LogosBook defaultBooksFolder: nil ]
]
