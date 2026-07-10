class c_1703295_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703295_6;
    c_1703295_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx01zzz00x11x0z0zxx1zzzx0x1z00zxxxxzzxzxzzzxxzzxxxxzxzzxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
