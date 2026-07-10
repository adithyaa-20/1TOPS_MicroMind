class c_1703004_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703004_6;
    c_1703004_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx1x00z0x110x1101x10xz100xz0xx1zxzxxxxxxxxxzxzzzzxxxxzxxzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
