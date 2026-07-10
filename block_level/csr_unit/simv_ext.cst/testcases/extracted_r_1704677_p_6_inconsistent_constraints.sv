class c_1704677_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704677_6;
    c_1704677_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zx0z0zz0zz1zz01zz0xx000zzxxzx0xxzzxzxzxxzxxzzxzzzzzzzxzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
