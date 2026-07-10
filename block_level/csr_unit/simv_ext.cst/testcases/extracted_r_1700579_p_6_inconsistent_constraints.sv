class c_1700579_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700579_6;
    c_1700579_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx111xz10z11xx0xz1xzz10x10z00xxzxzxxxxzzxzxzxxzzzxxxzxzxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
