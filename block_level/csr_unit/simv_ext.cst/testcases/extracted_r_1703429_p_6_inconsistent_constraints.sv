class c_1703429_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703429_6;
    c_1703429_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1z1z0zz0x1x00xxxx1010z0zxzx011zzzxxzzzxxxxxzzzxxzxzxxxzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
