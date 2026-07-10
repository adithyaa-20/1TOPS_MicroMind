class c_1702261_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702261_6;
    c_1702261_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1x110x00x1xx11zx0100zzzxx0xx1zxxxxxzzzzxxxxzzxxxzxxzxxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
