"
I am a chapter of a Logos book: a title and the plain markdown text of the chapter. When activated in the book view I ask the view to announce me so the editor loads my text.
"
Class {
	#name : 'LogosChapter',
	#superclass : 'LogosTreeItem',
	#instVars : [
		'text'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'activation' }
LogosChapter >> activateOn: aLogosBookView [
	"Let the book view know this chapter was selected in the tree, so the editor panel can load my text."

	aLogosBookView notifyChapterSelection: self
]

{ #category : 'initialization' }
LogosChapter >> initialize [

	super initialize.
	text := ''
]

{ #category : 'accessing' }
LogosChapter >> markdownContent [

	"The single markdown document of a chapter is its text."

	^ text

]

{ #category : 'accessing' }
LogosChapter >> markdownContent: aString [

	text := aString

]

{ #category : 'saving' }
LogosChapter >> persistUsing: aLogosBook [

	aLogosBook saveChapter: self

]

{ #category : 'accessing' }
LogosChapter >> text [

	^ text
]

{ #category : 'accessing' }
LogosChapter >> text: aString [

	text := aString
]
