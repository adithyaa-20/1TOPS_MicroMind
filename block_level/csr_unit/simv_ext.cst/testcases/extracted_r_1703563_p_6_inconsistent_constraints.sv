class c_1703563_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703563_6;
    c_1703563_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zz10zx1z011x000xxzzz0x0zxzz0zzxxxzxzxzxzzxzxzxzzxzxzzzxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
