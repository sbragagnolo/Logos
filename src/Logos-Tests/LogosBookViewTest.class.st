"
I test the LogosBookView without any real UI: empty tree roots without a model, the roots contract with a book, and the activation notifications (a chapter announces a LogosChapterSelected through the notification center, a part does not announce anything).
"
Class {
	#name : 'LogosBookViewTest',
	#superclass : 'TestCase',
	#instVars : [
		'view',
		'book',
		'received'
	],
	#category : 'Logos-Tests-View',
	#package : 'Logos-Tests',
	#tag : 'View'
}

{ #category : 'private' }
LogosBookViewTest >> recordAnnouncement: anAnnouncement [

	received add: anAnnouncement
]

{ #category : 'running' }
LogosBookViewTest >> setUp [

	super setUp.
	book := LogosBook newWutan.
	view := LogosBookView basicNew.
	view setModelBeforeInitialization: book.
	view initialize
]

{ #category : 'tests' }
LogosBookViewTest >> testActivatingChapterAnnouncesChapterSelected [

	| activatedChapter |
	received := OrderedCollection new.
	activatedChapter := book parts first chapters first.
	view := LogosBookView basicNew.
	view initialize.
	view notificationCenter: Announcer new.
	view notificationCenter when: LogosChapterSelected send: #recordAnnouncement: to: self.
	activatedChapter activateOn: view.
	self
		assert: received size equals: 1;
		assert: received first class equals: LogosChapterSelected;
		assert: received first chapter == activatedChapter
]

{ #category : 'tests' }
LogosBookViewTest >> testActivatingPartDoesNotAnnounce [

	received := OrderedCollection new.
	view := LogosBookView basicNew.
	view initialize.
	view notificationCenter: Announcer new.
	view notificationCenter when: LogosChapterSelected send: #recordAnnouncement: to: self.
	book parts first activateOn: view.
	self assert: received isEmpty
]

{ #category : 'tests' }
LogosBookViewTest >> testCommandButtonsRowHoldsFourButtons [
	| group |
	group := view panelWidgetActions.
	self assert: (group entries size) equals: 4.
	#('Open' 'Save' 'Save in' 'Export') do: [ :eachName |
		self assert: ((((group entries collect: [ :each | each printString ]) joinUsing: '|') findString: eachName startingAt: 1) > 0)
			description: 'missing name in panel actions' ]
]

{ #category : 'tests' }
LogosBookViewTest >> testLayoutIsASpecLayout [
	self assert: (view layout asSpLayout) notNil
]

{ #category : 'tests' }
LogosBookViewTest >> testTreeRootsAreEmptyWithoutModel [

	view := LogosBookView basicNew.
	view initialize.
	self assert: view treeRoots isEmpty
]

{ #category : 'tests' }
LogosBookViewTest >> testTreeRootsAreTheBookParts [

	view := LogosBookView basicNew.
	view setModelBeforeInitialization: book.
	view initialize.
	self assert: view treeRoots asArray equals: book parts asArray
]
