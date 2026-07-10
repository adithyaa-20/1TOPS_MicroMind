class c_1703258_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703258_6;
    c_1703258_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z00xzx10z1zzz10111x1xxz1011x111zxzzzzxzxxxxxzxzzzxzxxzxzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
