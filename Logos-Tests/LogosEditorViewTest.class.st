"
I test the LogosEditorView without any real UI: the markdown language wiring, loading the chapter text through the model, persisting with saveChapter, the Ctrl+S internal shortcut entry and saving when there is no model. Note: languageManager languageWithId: resolves through the GTK FFI and cannot run headless; the full resolution is verified in the live image.
"
Class {
	#name : 'LogosEditorViewTest',
	#superclass : 'TestCase',
	#instVars : [
		'view',
		'chapter'
	],
	#category : 'Logos-Tests-View',
	#package : 'Logos-Tests',
	#tag : 'View'
}

{ #category : 'running' }
LogosEditorViewTest >> setUp [

	super setUp.
	chapter := LogosChapter new title: 'La fundación de Wutan'
]

{ #category : 'tests' }
LogosEditorViewTest >> testEditorLanguageIsMarkdown [

	view := LogosEditorView basicNew.
	view initialize.
	self assert: view editorPresenter language equals: 'markdown'
]

{ #category : 'tests' }
LogosEditorViewTest >> testLanguageManagerUnderstandsLanguageResolution [

	view := LogosEditorView basicNew.
	view initialize.
	self assert: (view editorPresenter languageManager respondsTo: #languageWithId:)
]

{ #category : 'tests' }
LogosEditorViewTest >> testSaveChapterPersistsEditorText [

	view := LogosEditorView basicNew.
	view setModelBeforeInitialization: chapter.
	view initialize.
	view editorPresenter text: 'Texto del capítulo guardado'.
	view saveChapter.
	self assert: chapter text equals: 'Texto del capítulo guardado'
]

{ #category : 'tests' }
LogosEditorViewTest >> testSaveShortcutPersistsChapterText [

	chapter := LogosChapter new title: 'Capítulo Ctrl S'.
	view := LogosEditorView basicNew.
	view setModelBeforeInitialization: chapter.
	view initialize.
	view editorPresenter text: 'Texto guardado con Ctrl+S'.
	(view editorPresenter ensureInternalActions entries
		 detect: [ :entry | entry name = 'shortcutCtrl+S' ]
		 ifNone: [ self fail: 'The editor internal actions do not include the Ctrl+S shortcut entry' ]) execute.
	self assert: chapter text equals: 'Texto guardado con Ctrl+S'
]

{ #category : 'tests' }
LogosEditorViewTest >> testSaveWithoutModelReturnsTrue [

	view := LogosEditorView basicNew.
	view initialize.
	self assert: view saveChapter
]

{ #category : 'tests' }
LogosEditorViewTest >> testSetModelBeforeInitializationLoadsChapterText [

	view := LogosEditorView basicNew.
	view setModelBeforeInitialization: chapter.
	view initialize.
	self assert: view editorPresenter text equals: chapter text
]
