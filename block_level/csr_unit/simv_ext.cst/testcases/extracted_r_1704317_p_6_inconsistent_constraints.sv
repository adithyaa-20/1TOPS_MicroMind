class c_1704317_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704317_6;
    c_1704317_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x1z01x1xx01101xzx1011xxzx0z1xxzxxzxxxxzzxxzxzxzxxzzzxzzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
