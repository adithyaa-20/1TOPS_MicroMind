class c_1704252_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704252_6;
    c_1704252_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xzz0zxz1xzx101x1z01x0z1xx1xzzxxzxxxzzxzzzzxzzxzzzxxzzxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
