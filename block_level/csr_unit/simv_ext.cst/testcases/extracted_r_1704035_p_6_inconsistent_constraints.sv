class c_1704035_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704035_6;
    c_1704035_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zzxxz0xxz0z11010z1x00z1xzx101xzzxxxzzxzzxzxxxzzzzzzxxzxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
