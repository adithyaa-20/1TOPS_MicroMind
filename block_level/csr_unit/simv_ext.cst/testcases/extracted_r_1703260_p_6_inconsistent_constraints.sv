class c_1703260_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703260_6;
    c_1703260_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zzx0zz11zx00z11z001xzzx0z1xzxxxxzxzzxzxxxxzxxxzxxzxzxxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
