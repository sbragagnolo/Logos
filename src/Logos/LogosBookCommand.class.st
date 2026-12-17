"
Announcement for book level commands raised by the library view (open from disk, change the save folder, export). The browser listens on the shared center and reacts with the dialogs and the model swap.

command is one of #open, #save, #saveIn or #export; book is the affected book (nil for #open).
"
Class {
	#name : 'LogosBookCommand',
	#superclass : 'LogosCharacterSelected',
	#instVars : [
		'command'
	],
	#category : 'Logos-Announcements',
	#package : 'Logos',
	#tag : 'Announcements'
}

{ #category : 'instance creation' }
LogosBookCommand class >> on: aCommandSymbol book: aLogosBook [
	"Answer a new book command announcement with a command and a book."

	^ self new
		book: aLogosBook;
		command: aCommandSymbol;
		yourself
]

{ #category : 'accessing' }
LogosBookCommand >> command [

	^ command
]

{ #category : 'accessing' }
LogosBookCommand >> command: aSymbol [

	command := aSymbol
]
