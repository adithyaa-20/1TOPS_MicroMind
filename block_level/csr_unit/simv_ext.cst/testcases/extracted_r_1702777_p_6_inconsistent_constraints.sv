class c_1702777_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702777_6;
    c_1702777_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110xzz11xzz0x0x0110101zz10011110zzxzzxzxzzxzxzxxxxzxxxxxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
