class c_405_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_405_5;
    c_405_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1z1xz01zxz000xxz1111xx0zx0xx1xxxxxzzzzxxxxxzzxxxxxxxxxzxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
