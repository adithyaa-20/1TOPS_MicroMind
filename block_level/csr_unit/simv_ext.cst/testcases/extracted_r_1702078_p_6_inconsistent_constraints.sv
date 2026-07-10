class c_1702078_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702078_6;
    c_1702078_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx1xx01x0zx01zzx1x0zx1xz000x11zxxzzxzzxzxzxxzzxzzzxzzzzzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
