class c_1702115_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702115_6;
    c_1702115_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1x0x1z10xzz1x1x1z00z1xz001xz0zxzzzzzzzzzzxxxxzzzxxxxxxzxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
