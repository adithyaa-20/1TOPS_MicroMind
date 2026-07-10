class c_1700726_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700726_6;
    c_1700726_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z10z00x101x10x0zxxx0xxx01xxzx0zxzxzzxxzzzzxzzxxxzzxzxxxxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
