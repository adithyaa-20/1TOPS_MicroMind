class c_1700877_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700877_6;
    c_1700877_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz1zxz101z10xxxx1x0xxxx0z0z11zzxxxxzzzxzzzzzxzxxxzzzxxxxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
