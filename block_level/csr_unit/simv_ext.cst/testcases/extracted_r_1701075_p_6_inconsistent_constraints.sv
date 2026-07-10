class c_1701075_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701075_6;
    c_1701075_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z10zz0xz000z1z1xzxx0z001x1xxx0xzxxzzzzzxxzzzzxxzzzzxxxxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
