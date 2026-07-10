class c_1701469_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701469_6;
    c_1701469_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzx1101xzx0zx0x0zzz1xx1xz1z0zz1xxzxzzzxzzxxzxxxzzxzxxxzzxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
