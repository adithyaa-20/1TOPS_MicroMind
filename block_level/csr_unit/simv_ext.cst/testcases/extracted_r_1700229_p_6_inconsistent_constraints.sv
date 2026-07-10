class c_1700229_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700229_6;
    c_1700229_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx00xz10x10xx0001x100110zx110zxzzxxxxxzzzzzzzzxxxxxxzzzzzzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
