class c_1703943_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703943_6;
    c_1703943_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx1zz1xx1z1xzx1100xzzx0110111zxxzzzxxzzxxzxxzzzxxzxzxxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
