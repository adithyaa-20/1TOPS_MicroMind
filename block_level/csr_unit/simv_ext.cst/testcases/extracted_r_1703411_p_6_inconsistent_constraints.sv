class c_1703411_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703411_6;
    c_1703411_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzzz10zx1z1zzx100x011zxxz1z1xz1zzxzxzxxxzzzzxxxxzzzxxxxzzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
