class c_1700827_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700827_6;
    c_1700827_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x010xzxzx1z100xx1110xx0z0z101x1xzzzzzxxzxxxzxxzzzxxxxxzxzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
