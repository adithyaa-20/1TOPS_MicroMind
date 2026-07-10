class c_1701480_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701480_6;
    c_1701480_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzxx10z10z0zzzzz1z0xz0zz0x000zxxzxzzxzzzzxzxzzzxxzxzzxzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
