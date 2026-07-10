class c_1703990_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703990_6;
    c_1703990_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzz110zz1zz01z01xxxz1xzxz00x10xzxzxzzxxxxxzxzxxzzzzzxxxzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
