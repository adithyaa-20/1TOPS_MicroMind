class c_359_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_359_5;
    c_359_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xxxx1101z1x1zx01x1z1100xxz1x10zxzxzzzzzzxxzzzzxzzxxxxxxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
