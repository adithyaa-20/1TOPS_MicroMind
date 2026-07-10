class c_1701837_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701837_6;
    c_1701837_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xx1z1x1xxz0zz1zz0x0x00z0z1xxz0xzzxzzzzzxxxxzzxzxxzzzzxxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
