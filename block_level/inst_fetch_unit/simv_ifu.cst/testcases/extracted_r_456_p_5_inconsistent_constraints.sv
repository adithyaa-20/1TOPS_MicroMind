class c_456_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_456_5;
    c_456_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zx1zx1zx100011x1010zx1zz111x10zzzzxxxzzzxxzxxxzxzxzxxzzzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
