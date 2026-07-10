class c_1700307_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700307_6;
    c_1700307_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0x0011xzz100z1x101z1z001z1zx1xxzxxzxzxzzzzzzzxzzzzzzxzzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
