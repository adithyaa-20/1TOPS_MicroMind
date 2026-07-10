class c_1704054_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704054_6;
    c_1704054_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1z1z00z0100zzxzzxx1xx10x1xzz0zxzxzxxzxxxzzzzzxzzzzzzxzxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
