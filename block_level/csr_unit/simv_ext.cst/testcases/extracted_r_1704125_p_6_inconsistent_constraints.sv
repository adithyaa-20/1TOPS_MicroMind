class c_1704125_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704125_6;
    c_1704125_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0000zzxxz01xz1xzz1xx110101z01001zzzxzzxxzzxxzzzxxxzzzxzzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
