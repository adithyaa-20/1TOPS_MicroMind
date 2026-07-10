class c_1702409_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702409_6;
    c_1702409_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzz0x11xzzz01z110xx0xx0z011xx11zzzzxxxxxxxxxxxzzxxzxzxzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
