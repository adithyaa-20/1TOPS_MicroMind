class c_1702279_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702279_6;
    c_1702279_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1z110z1x10z010xzzx00xz100z10x1zxzxzzxxzzzxzxzxzxzxzzzzzxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
