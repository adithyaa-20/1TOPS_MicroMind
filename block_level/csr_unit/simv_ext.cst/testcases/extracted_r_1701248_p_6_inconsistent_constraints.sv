class c_1701248_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701248_6;
    c_1701248_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zxx1xzzxxxz10z1001011xzx01xxx0zxzxxzxzzzxxxxxzxzxxzzzxzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
