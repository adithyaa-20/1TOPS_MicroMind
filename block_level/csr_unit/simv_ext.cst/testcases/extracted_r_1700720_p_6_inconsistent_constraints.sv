class c_1700720_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700720_6;
    c_1700720_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0zzz0zz1z011zxzzxxxxxxz110zx0zzxzzzxxxxxxxzzzxzxxzxzzxzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
