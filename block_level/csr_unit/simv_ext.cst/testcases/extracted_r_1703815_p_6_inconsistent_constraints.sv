class c_1703815_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703815_6;
    c_1703815_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzz00zxx1xzxzxzx110zzxz1zzx1zx1zzxxzxxxxxxzxzxxxzzzzxxxxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
