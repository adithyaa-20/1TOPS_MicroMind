class c_1704230_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704230_6;
    c_1704230_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0z0zx01x0zz00xz0z0111xx00zx001zzzzzzzzxxxzxzxxxxxxzxzxxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
