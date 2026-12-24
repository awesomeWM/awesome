/*
 * Helper for test-focus-stale.lua.
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program; if not, write to the Free Software Foundation, Inc.,
 * 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
 *
 */

#include <xcb/xcb.h>
#include <stdio.h>
#include <stdlib.h>

/*
 * Usage: test-focus-stale [WINDOW]
 *
 * If a window is given, give it the input focus behind the window manager's
 * back, like a client calling XSetInputFocus() would do. Afterwards, print the
 * window which has the input focus.
 */
int
main(int argc, char **argv)
{
    xcb_connection_t *c = xcb_connect(NULL, NULL);
    xcb_get_input_focus_reply_t *reply;

    if(xcb_connection_has_error(c))
    {
        fprintf(stderr, "Could not connect to the X server\n");
        return EXIT_FAILURE;
    }

    if(argc > 1)
        xcb_set_input_focus(c, XCB_INPUT_FOCUS_PARENT,
                            strtoul(argv[1], NULL, 0), XCB_CURRENT_TIME);

    /* This also makes sure that the server handled the above request */
    reply = xcb_get_input_focus_reply(c, xcb_get_input_focus(c), NULL);
    if(!reply)
    {
        fprintf(stderr, "Could not query the input focus\n");
        return EXIT_FAILURE;
    }

    printf("%lu\n", (unsigned long) reply->focus);

    free(reply);
    xcb_disconnect(c);
    return EXIT_SUCCESS;
}

// vim: filetype=c:expandtab:shiftwidth=4:tabstop=8:softtabstop=4:textwidth=80
