class c_1700120_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700120_6;
    c_1700120_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z0zz11111x1x01x1zxz0zz00zz110xxzzxzzzzxxxzzxzxxxxzzzzxxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
