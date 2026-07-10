class c_1704529_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704529_6;
    c_1704529_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx01xzz1zx01101x111x1110z101zx1xxxxzzxxzzxxxzxxxzzxzzzxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
