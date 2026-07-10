class c_1701589_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701589_6;
    c_1701589_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10011xxzx1000zzx1xx0x01zzxxx0x1xzxxzxxzxzxxzxxzzzzzxzzxxzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
