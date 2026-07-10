class c_1701321_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701321_6;
    c_1701321_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011xz0xxxzz01zz1x0xz11xz0x001110xzzxzzzxxxzxxxxzzzxzxzxxzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
