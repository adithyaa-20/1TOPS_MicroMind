class c_1702438_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702438_6;
    c_1702438_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z110x1x001xx101z010xxxx11zx00z1zxzzzzzxxxzzzzxzzzzxxzxxxxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
