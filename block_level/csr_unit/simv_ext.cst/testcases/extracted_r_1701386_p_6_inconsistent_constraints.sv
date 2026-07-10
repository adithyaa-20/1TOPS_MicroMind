class c_1701386_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701386_6;
    c_1701386_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110zx1zz1zx1z1xzz1xxzx11110x0x1zzzzxzzzzxzxzzxzzzxzzzxxzzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
