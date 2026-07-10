class c_1705143_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705143_6;
    c_1705143_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx101111x11z1xxx0xz01zx0x11z10zzzzzxzzxxxxzzxxzxzxxzzzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
