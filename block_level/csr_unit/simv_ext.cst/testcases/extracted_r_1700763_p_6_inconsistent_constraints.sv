class c_1700763_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700763_6;
    c_1700763_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x101x10011zx1zxxz1xxx00x1xz0zxzxxzzzzzxxxzxzzzxzxzxxxxxxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
