class c_1701824_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701824_6;
    c_1701824_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1zx10xz1z110xx100xx11zxz1zxx1xxxxzzzzxzzxzxzzzzxzxzxzxzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
