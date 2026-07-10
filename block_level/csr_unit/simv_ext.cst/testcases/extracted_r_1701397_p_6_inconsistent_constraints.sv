class c_1701397_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701397_6;
    c_1701397_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z10z0011x0xzzxz0x0xz11z1x1x0xzzzzzzxxxzxzxxzzxzxzxzzzxzzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
