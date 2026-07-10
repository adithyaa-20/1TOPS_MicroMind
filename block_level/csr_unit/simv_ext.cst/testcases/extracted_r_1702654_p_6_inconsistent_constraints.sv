class c_1702654_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702654_6;
    c_1702654_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz1zxzx0x0x001z111x0xz10z10xx00zzzxxxxzzxxzzzzxzzxxzxzzxzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
