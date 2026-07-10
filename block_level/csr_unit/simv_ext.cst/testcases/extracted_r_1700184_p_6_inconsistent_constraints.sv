class c_1700184_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700184_6;
    c_1700184_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101x1x1zz11zxz1xx1xz1zz1z1z0001zzzxxxzzzzzxxxzzxxzzxzzzxzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
