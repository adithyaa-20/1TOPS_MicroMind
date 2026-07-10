class c_1701347_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701347_6;
    c_1701347_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xx011xz0xxxz101xz1x010zz1x000xxxzxxxzxzzzxxzzzxxzxzzzxxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
