# Guide: when it speaks and when it stays silent

The guide is a small dot beside the pointer, invisible unless it has something to say.

Speaks only when: the pointer rests on a control for about 0.65 s; it has not already explained that control; on phones, after a tap, with Do it / Cancel.

Silent when: the user is typing or a field has focus (2.5 s after the last key); a contact sheet or chat is open; the pointer is moving; the user ignored recent tips (delay grows; after 6 ignored, hover tips stop).

Never blocks: hover tips ignore the pointer, sit clear of the control, fade after 5.5 s. Mute: the small "Guide: on" button. Respects reduced motion.
Tests: t_guide, t_calm, t_overlap.
