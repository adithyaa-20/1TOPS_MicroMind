class c_1701053_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701053_6;
    c_1701053_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110zzx1111x1101010010zz11z0x1x1xxxzzzxxxzxzxxzxzxxxzzzzxzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
